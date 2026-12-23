#import <stdbool.h>
#import <stddef.h>
#import <stdint.h>

#pragma clang assume_nonnull begin

typedef struct __BOMStorage *BOMStorageRef;
typedef struct __BOMTree *BOMTreeRef;
typedef struct __BOMTreeIterator *BOMTreeIteratorRef;

/// 0 is no block
typedef uint32_t BOMBlockID;

// Every `int` result is 0 on success

BOMStorageRef _Nullable BOMStorageNew(const char *path);
BOMStorageRef _Nullable BOMStorageOpen(const char *path, bool forWriting);
int BOMStorageCommit(BOMStorageRef storage);
int BOMStorageCompact(BOMStorageRef storage);
void BOMStorageFree(BOMStorageRef storage);

BOMBlockID BOMStorageGetNamedBlock(BOMStorageRef storage, const char *name);
BOMBlockID BOMStorageNewNamedBlock(BOMStorageRef storage, const char *name);
uint32_t BOMStorageSizeOfBlock(BOMStorageRef storage, BOMBlockID block);
int BOMStorageCopyFromBlock(BOMStorageRef storage, BOMBlockID block, void *buffer);
int BOMStorageCopyToBlock(BOMStorageRef storage, BOMBlockID block, const void *buffer, size_t length);

BOMTreeRef _Nullable BOMTreeOpenWithName(BOMStorageRef storage, const char *name, bool forWriting);
BOMTreeRef _Nullable BOMTreeNewWithName(BOMStorageRef storage, const char *name);
int BOMTreeCommit(BOMTreeRef tree);
void BOMTreeFree(BOMTreeRef tree);
int BOMTreeSetValue(BOMTreeRef tree, const void *key, size_t keyLength, const void *value, size_t valueLength);
/// Fails on a tree that wasn't opened for writing
int BOMTreeRemoveValue(BOMTreeRef tree, const void *key, size_t keyLength);
/// Owned by the tree, and overwritten by its next lookup
const void *_Nullable BOMTreeGetValue(BOMTreeRef tree, const void *key, size_t keyLength);
int BOMTreeGetValueSize(BOMTreeRef tree, const void *key, size_t keyLength, size_t *size);

BOMTreeIteratorRef _Nullable BOMTreeIteratorNew(
    BOMTreeRef tree,
    void *_Nullable reserved1,
    void *_Nullable reserved2,
    void *_Nullable reserved3
);
int BOMTreeIteratorIsAtEnd(BOMTreeIteratorRef iterator);
void BOMTreeIteratorNext(BOMTreeIteratorRef iterator);
const void *BOMTreeIteratorKey(BOMTreeIteratorRef iterator);
uint32_t BOMTreeIteratorKeySize(BOMTreeIteratorRef iterator);
const void *BOMTreeIteratorValue(BOMTreeIteratorRef iterator);
uint32_t BOMTreeIteratorValueSize(BOMTreeIteratorRef iterator);
void BOMTreeIteratorFree(BOMTreeIteratorRef iterator);

#pragma clang assume_nonnull end
